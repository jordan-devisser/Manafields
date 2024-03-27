extends Context_Mode
class_name Wizard_Mode

const ABILITY_RANGE = 5

var num_push_squares : int = 0

var grid_was_visible : bool

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)

	ui_manager.set_tooltip_constant("Units shown in red will be pushed away from the Wizard. Press Confirm or Cancel.")

	# Record initial state of grid toggle off/on (in order to set it back on cleanup)
	self.grid_was_visible = grid_manager.grid_visible
	
	var wizard_unit = client_manager.selected_unit
	var order_points_cost = client_manager.evaluate_ability_cost(wizard_unit)
	
	ui_manager.enable_cancel_confirm_buttons(order_points_cost, 0)
	ui_manager.disable_confirm_button(true)
	
	# Toggle the grid on during movement if it is off
	if !self.grid_was_visible:
		grid_manager.show_grid()
	
	# 1) Determine targets in range
	var ability_squares = grid_manager.get_ability_range_squares(client_manager.selected_unit.grid_xy, ABILITY_RANGE, true)
	var eligible_units = []
	for square in ability_squares:
		var unit = client_manager.get_unit_at_position(square)
		if unit != null:
			if unit.player_index != client_manager.match_state.active_player:
				eligible_units.append(unit)
	
	# Separate eligible units into the directions they will be pushed
	var push_right = []
	var push_left = []
	var push_up = []
	var push_down = []

	var wizard_x = client_manager.selected_unit.grid_xy.x
	var wizard_y = client_manager.selected_unit.grid_xy.y

	for target in eligible_units:
		var target_x = target.grid_xy.x
		var target_y = target.grid_xy.y

		# PUSH RIGHT IF: Target has same y, but greater x than Wizard
		if target_y == wizard_y && target_x > wizard_x:
			push_right.append(target)
		
		# PUSH LEFT IF: Target has same y, but lesser x than Wizard
		elif target_y == wizard_y && target_x < wizard_x:
			push_left.append(target)
		
		# PUSH UP IF: Target has a lesser y than Wizard
		elif target_y < wizard_y:
			push_up.append(target)
		
		# PUSH DOWN IF: Target has a greater y than Wizard
		elif target_y > wizard_y:
			push_down.append(target)
	
	# For each group of units, sort them by a coordinate so that they are ordered from furthest away to closest
	push_right.sort_custom(func(a,b): return a.grid_xy.x > b.grid_xy.x)
	push_left.sort_custom(func(a,b): return a.grid_xy.x < b.grid_xy.x)
	push_up.sort_custom(func(a,b): return a.grid_xy.y < b.grid_xy.y)
	push_down.sort_custom(func(a,b): return a.grid_xy.y > b.grid_xy.y)

	# Queue these moves, with their potential destination squares
	var moves = [] # Array of Dicts, schema: { target : Unit, first_square : Vector2, second_square : Vector2, third_square : Vector2 }

	for target in push_right:
		moves.append({
			"target": target,
			"first_square": Vector2(target.grid_xy.x + 1, target.grid_xy.y),
			"second_square": Vector2(target.grid_xy.x + 2, target.grid_xy.y),
			"third_square": Vector2(target.grid_xy.x + 3, target.grid_xy.y),
		})
	
	for target in push_left:
		moves.append({
			"target": target,
			"first_square": Vector2(target.grid_xy.x - 1, target.grid_xy.y),
			"second_square": Vector2(target.grid_xy.x - 2, target.grid_xy.y),
			"third_square": Vector2(target.grid_xy.x - 3, target.grid_xy.y),
		})
	
	for target in push_up:
		moves.append({
			"target": target,
			"first_square": Vector2(target.grid_xy.x, target.grid_xy.y - 1),
			"second_square": Vector2(target.grid_xy.x, target.grid_xy.y - 2),
			"third_square": Vector2(target.grid_xy.x, target.grid_xy.y - 3),
		})
	
	for target in push_down:
		moves.append({
			"target": target,
			"first_square": Vector2(target.grid_xy.x, target.grid_xy.y + 1),
			"second_square": Vector2(target.grid_xy.x, target.grid_xy.y + 2),
			"third_square": Vector2(target.grid_xy.x, target.grid_xy.y + 3),
		})
	
	# Simulate these moves, highlighting the origin square and all squares traveled by pushed units
	var push_squares = []

	var spaces_freed = []
	var spaces_taken = []

	for move in moves:
		var target : Unit = move.target
		var first_square : Vector2 = move.first_square
		var second_square : Vector2 = move.second_square
		var third_square : Vector2 = move.third_square

		# Highlight the unit's origin square, even if they do not get pushed
		push_squares.append(target.grid_xy)

		if grid_manager.is_within_grid(first_square):
			var first_value = client_manager.match_state.grid_array[first_square.x][first_square.y]
			# DENY IF:
				# Grid value isn't empty & that grid value does not appear in spaces freed
				# That grid value appears in spaces taken
			if (first_value not in [0] && first_value not in spaces_freed) || first_value in spaces_taken:
				# Nowhere for this unit to move - skip them entirely
				print("A Nowhere for " + target.pretty_name + " to go!")
				print("FIRST VALUE: " + str(first_value))
				print("SPACES FREED: " + str(spaces_freed))
				print("SPACES TAKEN: " + str(spaces_taken))
				continue
		else:
			print("B Nowhere for " + target.pretty_name + " to go!")
			continue
		
		if grid_manager.is_within_grid(second_square):
			var second_value = client_manager.match_state.grid_array[second_square.x][second_square.y]
			if (second_value not in [0] && second_value not in spaces_freed) || second_value in spaces_taken:
				# No second square for this unit to move into - resolve move to first square
				spaces_freed.append(target.grid_xy)
				spaces_taken.append(first_square)
				push_squares.append(first_square)
				print(target.pretty_name + " pushed one square!")
				continue
		else:
			# No second square for this unit to move into - resolve move to first square
			spaces_freed.append(target.grid_xy)
			spaces_taken.append(first_square)
			push_squares.append(first_square)
			print(target.pretty_name + " pushed one square!")
			continue
		
		if grid_manager.is_within_grid(third_square):
			var third_value = client_manager.match_state.grid_array[third_square.x][third_square.y]
			if (third_value not in [0] && third_value not in spaces_freed) || third_value in spaces_taken:
				# No third square available, move to second
				spaces_freed.append(target.grid_xy)
				spaces_taken.append(second_square)
				push_squares.append(first_square)
				push_squares.append(second_square)
				print(target.pretty_name + " pushed one square!")
				continue
			else:
				# Successfully resolve move to third square
				spaces_freed.append(target.grid_xy)
				spaces_taken.append(third_square)
				push_squares.append(first_square)
				push_squares.append(second_square)
				push_squares.append(third_square)
				print(target.pretty_name + " pushed one square!")
				continue
		else:
			# No third square available, move to second
			spaces_freed.append(target.grid_xy)
			spaces_taken.append(second_square)
			push_squares.append(first_square)
			push_squares.append(second_square)
			print(target.pretty_name + " pushed one square!")
			continue
	
	# Record number of push_squares
	self.num_push_squares = push_squares.size()
	if self.num_push_squares > 0:
		ui_manager.disable_confirm_button(false)
	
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
	# Do not allow a push if it would have no results
	if self.num_push_squares > 0:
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
