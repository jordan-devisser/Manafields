extends Context_Mode
class_name Drummer_Mode

var eligible_units = []

const ABILITY_RANGE = 3

var grid_was_visible : bool

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	ui_manager.set_tooltip_constant("Press Confirm to heal 2 HP on all friendly Troops within 3 (or 3 HP if that unit is adjacent to enemies).")
	
	var unit = client_manager.selected_unit
	var order_points_cost = client_manager.evaluate_ability_cost(unit)
	
	# Show the Cancel / Confirm buttons, but disable the Confirm button (show it later when at least one target is selected)
	ui_manager.enable_cancel_confirm_buttons(order_points_cost, 0)
	
	# Record initial state of grid toggle off/on (in order to set it back on cleanup)
	self.grid_was_visible = grid_manager.grid_visible
	
	# Toggle the grid on during movement if it is off
	if !self.grid_was_visible:
		grid_manager.show_grid()

	get_eligible_units_and_highlight()

func get_eligible_units_and_highlight():
	self.eligible_units = []
	
	var drummer_pos = client_manager.selected_unit.grid_xy
	var ability_range_squares = grid_manager.get_ability_range_squares(drummer_pos, ABILITY_RANGE, true)
	var eligible_unit_squares = []
	
	for square in ability_range_squares:
		if grid_manager.is_within_grid(square):
			var unit = client_manager.get_unit_at_position(square)
			if unit != null:
				if unit.player_index == client_manager.match_state.active_player:
					# Only capture Troops in range
					if unit is Troops_Unit:
						eligible_units.append(unit)
						eligible_unit_squares.append(square)
	
	grid_manager.highlight_healing_squares(ability_range_squares)
	grid_manager.highlight_march_squares(eligible_unit_squares)

func get_context_name() -> String:
	return "Drummer_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	# Abort this context on unit click
	return false

func empty_square_clicked(grid_xy : Vector2) -> bool:
	# Abort this context on empty square click
	return true

func pressed_confirm() -> bool:
	client_manager.submit_action_drummer_ability()
	return true

func pressed_cancel() -> bool:
	# Abort this context
	return false

func ok_to_drag(unit_data : Unit) -> bool:
	# Ignore
	return true

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	# Ignore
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

	grid_manager.remove_tile_highlights()
	ui_manager.disable_cancel_confirm_buttons()
