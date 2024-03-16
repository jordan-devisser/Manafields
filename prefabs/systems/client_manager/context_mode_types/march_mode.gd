extends Context_Mode
class_name March_Mode

var selected_unit : Unit = null
var legal_squares : Array = [] # Array of Vector2

var submittable_coords = null

var grid_was_visible : bool = false

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	ui_manager.set_tooltip_constant("Move this unit to a square in range, then press Confirm. You cannot end this move adjacent to enemies (including diagonally).")
	
	self.selected_unit = client_manager.selected_unit
	
	# Record initial state of grid toggle off/on (in order to set it back on cleanup)
	self.grid_was_visible = grid_manager.grid_visible
	
	# Toggle the grid on during movement if it is off
	if !self.grid_was_visible:
		grid_manager.show_grid()
	
	# Show the Cancel / Confirm buttons, but disable the Confirm button (show it later when destination is selected)
	var unit = client_manager.selected_unit
	var march_cost = client_manager.evaluate_march_cost(unit)
	ui_manager.enable_cancel_confirm_buttons(march_cost, 0)
	ui_manager.disable_confirm_button(true)
	
	# Get all legal squares, then remove squares that are adjacent to enemies (incl. diagonally)
	var all_squares = grid_manager.get_legal_squares(selected_unit.player_index, selected_unit.speed, selected_unit.grid_xy, false, true)
	
	if selected_unit is Zombie_Unit:
		# Zombies are allowed to end a march in combat
		self.legal_squares = all_squares
	else:
		self.legal_squares = []
	
		for square in all_squares:
			if client_manager.get_adjacent_enemies_at_position(square, client_manager.local_player_index, true).size() == 0:
				self.legal_squares.append(square)
	
	# Highlight legal move squares
	grid_manager.highlight_march_squares(legal_squares)
	
	# If the unit has a shooting profile, also highlight their shoot range
	if selected_unit.shooting != null:
		grid_manager.highlight_shoot_squares(selected_unit.player_index, selected_unit.speed, selected_unit.grid_xy, true, true, selected_unit.shooting.range)

func get_context_name() -> String:
	return "March_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	# When this context mode is created, a unit selection implicitly exists on Client_Manager.
	# - Therefore, if another unit is clicked and this method is called, return FALSE to indicate
	# 	to the Client_Manager that this context mode should be cleaned up and destroyed.
	# - However, if the same unit is clicked, return true and allow the context to remain.
	
	if client_manager.selected_unit != null:
		if unit_data.instance_id == client_manager.selected_unit.instance_id:
			return true
		else:
			return false
	
	return true

func empty_square_clicked(grid_xy : Vector2) -> bool:
	# Ignore empty square clicks in positions that are legal moves
	if !(grid_xy in self.legal_squares):
		# Flagging false indicates that this context should be destroyed
		return false
	
	return true

func pressed_confirm() -> bool:
	if submittable_coords != null:
		client_manager.submit_action_march(client_manager.selected_unit, submittable_coords)
	return true

func pressed_cancel() -> bool:
	# Abort this context
	return false

func ok_to_drag(unit_data : Unit) -> bool:
	if unit_data.instance_id != selected_unit.instance_id || submittable_coords != null:
		return false
	
	var target_coords = grid_manager.grid_xy_from_mouse()
	
	if (unit_data.player_index == client_manager.local_player_index) && (client_manager.match_state.active_player == client_manager.local_player_index) && grid_manager.mouse_is_on_game_board():
			if target_coords in self.legal_squares:
				if client_manager.evaluate_can_march(unit_data, client_manager.evaluate_march_cost(unit_data)):
					return true
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	# "snap" the unit back to origin pos while validating
	grid_manager.redraw_all_units(false)
	
	var square_is_legal = coords in self.legal_squares
	if square_is_legal:
		# do not allow a player to "Move" onto the same space
		if unit_data.grid_xy != coords:
			submittable_coords = coords

			# Enable the Confirm button, now that a destination has been selected
			ui_manager.disable_confirm_button(false)

			grid_manager.draw_unit_as_ghost(unit_data, coords)
			# THIS IS NAUGHTY
			client_manager.server_facade.submit_ghost_event(unit_data.instance_id, coords)
	else:
		print("MARCH_MODE: DEBUG - Attempted to March unit onto illegal square!")
	
	return true

func toggle_grid() -> bool:
	# No behaviour - force grid on during movement!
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

	ui_manager.disable_cancel_confirm_buttons()
	
	# Remove movement highlights
	grid_manager.remove_tile_highlights()
