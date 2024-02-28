extends Context_Mode
class_name Wizard_Mode

const ABILITY_RANGE = 4

var grid_was_visible : bool

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)

	ui_manager.set_tooltip_constant("Units shown in red will be pushed away from the Wizard. Press Confirm or Cancel.")

	# Record initial state of grid toggle off/on (in order to set it back on cleanup)
	self.grid_was_visible = grid_manager.grid_visible
	
	var wizard_unit = client_manager.selected_unit
	var order_points_cost = client_manager.evaluate_ability_cost(wizard_unit)
	
	ui_manager.enable_cancel_confirm_buttons(order_points_cost, 0)
	
	# Toggle the grid on during movement if it is off
	if !self.grid_was_visible:
		grid_manager.show_grid()
	
	# 1) Determine targets in range
	var ability_squares = grid_manager.get_ability_range_squares(client_manager.selected_unit.grid_xy, ABILITY_RANGE, true)
	var push_targets = []
	for square in ability_squares:
		var unit = client_manager.get_unit_at_position(square)
		if unit != null:
			if unit.player_index != client_manager.match_state.active_player:
				push_targets.append(unit)
	
	# 2) For each target, determine direction and squares moved
	var push_squares = []
	for target in push_targets:
		var origin_x = client_manager.selected_unit.grid_xy.x
		var origin_y = client_manager.selected_unit.grid_xy.y
		
		var square_one = null
		var square_two = null
		
		# If the target shares a y position with the Wizard, or has a y +1/-1, they will be pushed Left or Right depending on x difference.
		# If the target does not share a y position, they will be pushed Up or Down depending on y difference.
		if target.grid_xy.y == origin_y:
			if target.grid_xy.x > origin_x:
				square_one = Vector2(target.grid_xy.x + 1, target.grid_xy.y)
				square_two = Vector2(target.grid_xy.x + 2, target.grid_xy.y)
			elif target.grid_xy.x < origin_x:
				square_one = Vector2(target.grid_xy.x - 1, target.grid_xy.y)
				square_two = Vector2(target.grid_xy.x - 2, target.grid_xy.y)
		elif target.grid_xy.y > origin_y:
			square_one = Vector2(target.grid_xy.x, target.grid_xy.y + 1)
			square_two = Vector2(target.grid_xy.x, target.grid_xy.y + 2)
		elif target.grid_xy.y < origin_y:
			square_one = Vector2(target.grid_xy.x, target.grid_xy.y - 1)
			square_two = Vector2(target.grid_xy.x, target.grid_xy.y - 2)
		
		# If the first square is not empty, skip this iteration of the loop (the target cannot be pushed at all)
		if grid_manager.is_within_grid(square_one):
			if client_manager.match_state.grid_array[square_one.x][square_one.y] not in [0]:
				continue
			else:
				push_squares.append(square_one)
		
		# If at least one push square is valid, also highlight the target's origin square
		push_squares.append(target.grid_xy)
		
		# If the second square is not empty, skip this iteration of the loop (the target will only be pushed one square)
		if grid_manager.is_within_grid(square_two):
			if client_manager.match_state.grid_array[square_two.x][square_two.y] not in [0]:
				continue
			else:
				push_squares.append(square_two)
	
	# 3) Highlight each move square
	grid_manager.highlight_red_squares(push_squares)
	
	# 4) Highlight all other squares in range
	var other_squares = []
	for square in ability_squares:
		if square not in push_squares:
			other_squares.append(square)
	
	grid_manager.highlight_healing_squares(other_squares)

func get_context_name() -> String:
	return "Wizard_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	# Abort context
	return false

func empty_square_clicked(grid_xy : Vector2) -> bool:
	# Abort context
	return false

func pressed_confirm() -> bool:
	client_manager.submit_action_wizard_ability()
	return true

func pressed_cancel() -> bool:
	# Abort context
	return false

func ok_to_drag(unit_data : Unit) -> bool:
	# Never drag in this context
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	# No behaviour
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
	
	ui_manager.disable_cancel_confirm_buttons()
	
	# Remove movement highlights
	grid_manager.remove_tile_highlights()
