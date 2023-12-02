extends Context_Mode
class_name Cleric_Mode

const ABILITY_RANGE = 3

var grid_was_visible : bool

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	ui_manager.enable_cancel_confirm_buttons()
	
	# Record initial state of grid toggle off/on (in order to set it back on cleanup)
	self.grid_was_visible = grid_manager.grid_visible
	
	# Toggle the grid on during movement if it is off
	if !self.grid_was_visible:
		grid_manager.show_grid()
	
	var ability_range_squares = grid_manager.get_ability_range_squares(client_manager.selected_unit.grid_xy, ABILITY_RANGE, true)
	grid_manager.highlight_healing_squares(ability_range_squares)

func get_context_name() -> String:
	return "Cleric_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	return false

func empty_square_clicked(grid_xy : Vector2) -> bool:
	return false

func pressed_confirm() -> bool:
	client_manager.submit_action_cleric_ability()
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
