extends Context_Mode
class_name Warmaster_Mode

var grid_was_visible : bool

var valid_targets : Array = [] # Array of Unit objects
var selected_target : Unit = null

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	ui_manager.set_tooltip_constant("Select an enemy unit in range to pull them towards you.")
	
	if client_manager.selected_unit == null:
		assert(false, "ERROR - Attempted to enter Warmaster Mode without a selected unit!")
		return

	# Record initial state of grid toggle off/on (in order to set it back on cleanup)
	self.grid_was_visible = grid_manager.grid_visible
	
	# Show the Cancel / Confirm buttons, but disable the Confirm button (show it later when a target is selected)
	var unit = client_manager.selected_unit
	var order_points_cost = client_manager.evaluate_ability_cost(unit)
	ui_manager.enable_cancel_confirm_buttons(order_points_cost, 0)
	ui_manager.disable_confirm_button(true)

	# Toggle the grid on during movement if it is off
	if !self.grid_was_visible:
		grid_manager.show_grid()
		
	# Determine the squares in ability range
	var x = client_manager.selected_unit.grid_xy.x
	var y = client_manager.selected_unit.grid_xy.y
	
	var north_1 = Vector2(x, y - 1)
	var north_2 = Vector2(x, y - 2)
	var north_3 = Vector2(x, y - 3)
	var north_4 = Vector2(x, y - 4)
	var east_1 = Vector2(x + 1, y)
	var east_2 = Vector2(x + 2, y)
	var east_3 = Vector2(x + 3, y)
	var east_4 = Vector2(x + 4, y)
	var south_1 = Vector2(x, y + 1)
	var south_2 = Vector2(x, y + 2)
	var south_3 = Vector2(x, y + 3)
	var south_4 = Vector2(x, y + 4)
	var west_1 = Vector2(x - 1, y)
	var west_2 = Vector2(x - 2, y)
	var west_3 = Vector2(x - 3, y)
	var west_4 = Vector2(x - 4, y)
	
	var ability_squares = [north_1, north_2, north_3, north_4, east_1, east_2, east_3, east_4, south_1, south_2, south_3, south_4, west_1, west_2, west_3, west_4]

	var squares_to_remove = []
	for square in ability_squares:
		# Remove squares that are not within the grid
		if !grid_manager.is_within_grid(square):
			squares_to_remove.append(square)
			continue
		
		# Remove terrain squares from consideration
		if client_manager.match_state.grid_array[square.x][square.y] in ["BT", "OT"]:
			squares_to_remove.append(square)
	
	for square in squares_to_remove:
		ability_squares.erase(square)

	# Highlight those squares red
	grid_manager.highlight_red_squares(ability_squares)
	
	# Get all valid targets within those squares
	self.valid_targets = []
	for square in ability_squares:
		var unit_on_square = client_manager.get_unit_at_position(square)
		if unit_on_square != null:
			if unit_on_square.player_index != client_manager.match_state.active_player:
				if get_pull_destination(unit_on_square.grid_xy) != null:
					valid_targets.append(unit_on_square)
	
func get_pull_destination(target_xy : Vector2):
	var origin_xy = client_manager.selected_unit.grid_xy
	
	# Determine if the target is L/R/U/D relative to origin
	var first_square
	var second_square
	var third_square
	
	if target_xy.x < origin_xy.x: # Target is on the left
		first_square = Vector2(target_xy.x + 1, target_xy.y)
		second_square = Vector2(target_xy.x + 2, target_xy.y)
		third_square = Vector2(target_xy.x + 3, target_xy.y)
	elif target_xy.x > origin_xy.x: # Target is on the right
		first_square = Vector2(target_xy.x - 1, target_xy.y)
		second_square = Vector2(target_xy.x - 2, target_xy.y)
		third_square = Vector2(target_xy.x - 3, target_xy.y)
	elif target_xy.y < origin_xy.y: # Target is above
		first_square = Vector2(target_xy.x, target_xy.y + 1)
		second_square = Vector2(target_xy.x, target_xy.y + 2)
		third_square = Vector2(target_xy.x, target_xy.y + 3)
	elif target_xy.y > origin_xy.y: # Target is below
		first_square = Vector2(target_xy.x, target_xy.y - 1)
		second_square = Vector2(target_xy.x, target_xy.y - 2)
		third_square = Vector2(target_xy.x, target_xy.y - 3)
	
	# Check one square in the direction from target to origin.
	# IF the square is not empty, the pull is impossible: RETURN NULL
	if grid_manager.is_within_grid(first_square):
			if client_manager.match_state.grid_array[first_square.x][first_square.y] not in [0]:
				return null
	
	# Check a second square in the direction from target to origin
	# IF that square is not free, RETURN the first square that was found to be empty
	if grid_manager.is_within_grid(second_square):
			if client_manager.match_state.grid_array[second_square.x][second_square.y] not in [0]:
				return first_square
	
	# Check a third square in the same direction
	# If that square is not free, return the second square, else return the third
	if grid_manager.is_within_grid(third_square):
		if client_manager.match_state.grid_array[third_square.x][third_square.y] not in [0]:
			return second_square
		else:
			return third_square

func get_context_name() -> String:
	return "Warmaster_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	if unit_data in valid_targets && selected_target == null:
		var pull_destination = get_pull_destination(unit_data.grid_xy)
		if pull_destination != null:
			selected_target = unit_data
			
			var unit = client_manager.selected_unit
			var order_points_cost = client_manager.evaluate_ability_cost(unit)
			
			# Enable the Confirm button, now that a target has been selected
			ui_manager.disable_confirm_button(false)
			
			grid_manager.draw_unit_as_ghost(unit_data, pull_destination)
			# THIS IS NAUGHTY
			client_manager.server_facade.submit_ghost_event(unit_data.instance_id, pull_destination)
	
	# Handle all unit clicks gracefully
	return true

func empty_square_clicked(grid_xy : Vector2) -> bool:
	# Abort context
	return false

func pressed_confirm() -> bool:
	client_manager.submit_action_warmaster_ability(selected_target)
	return true

func pressed_cancel() -> bool:
	# Abort context
	return false

func ok_to_drag(unit_data : Unit) -> bool:
	# Always false
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	# No behaviour, handle gracefully
	return true

func toggle_grid() -> bool:
	# No behaviour, handle gracefully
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
