extends Context_Mode
class_name Cleric_Mode

const ABILITY_RANGE = 3

var grid_was_visible : bool

var eligible_units : Array = []
var target_unit : Unit = null

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	ui_manager.set_tooltip_constant("Select a friendly unit in range to fully heal them.\n(Cannot select self.)")
	
	# Record initial state of grid toggle off/on (in order to set it back on cleanup)
	self.grid_was_visible = grid_manager.grid_visible
	
	# Toggle the grid on during movement if it is off
	if !self.grid_was_visible:
		grid_manager.show_grid()
	
	# Show the Cancel / Confirm buttons, but disable the Confirm button (show it later when a target is selected)
	var unit = client_manager.selected_unit
	var order_points_cost = client_manager.evaluate_ability_cost(unit)
	ui_manager.enable_cancel_confirm_buttons(order_points_cost, 0)
	ui_manager.disable_confirm_button(true)

	var ability_range_squares = grid_manager.get_ability_range_squares(client_manager.selected_unit.grid_xy, ABILITY_RANGE, true)
	
	# Erase origin from ability squares (Cleric cannot heal self)
	ability_range_squares.erase(client_manager.selected_unit.grid_xy)
	
	for square in ability_range_squares:
		var unit_on_square = client_manager.get_unit_at_position(square)
		if unit_on_square != null:
			# Unit is only eligible if 1) they are friendly, 2) they have taken damage, 3) they are not the Cleric themselves
			if unit_on_square.player_index == client_manager.match_state.active_player && unit_on_square.hp_lost > 0 && unit_on_square.instance_id != client_manager.selected_unit.instance_id:
				eligible_units.append(unit_on_square)
	
	grid_manager.highlight_healing_squares(ability_range_squares)

func get_context_name() -> String:
	return "Cleric_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	if unit_data in eligible_units:
		if target_unit != null:
			target_unit = null
			grid_manager.redraw_all_units(false)
		
		target_unit = unit_data
		grid_manager.draw_unit_as_ghost(unit_data, unit_data.grid_xy)

		# Enable the Confirm button, now that a target has been selected
		ui_manager.disable_confirm_button(false)
	return true

func empty_square_clicked(grid_xy : Vector2) -> bool:
	return false

func pressed_confirm() -> bool:
	if target_unit != null:
		client_manager.submit_action_cleric_ability(target_unit)
	return true

func pressed_cancel() -> bool:
	return false

func ok_to_drag(unit_data : Unit) -> bool:
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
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
	grid_manager.remove_tile_highlights()
	ui_manager.disable_cancel_confirm_buttons()
