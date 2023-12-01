extends Context_Mode
class_name Cleric_Mode

const ABILITY_RANGE = 3

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	ui_manager.enable_cancel_confirm_buttons()
	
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
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func cleanup():
	grid_manager.redraw_all_units(false)
	grid_manager.remove_tile_highlights()
	ui_manager.disable_cancel_confirm_buttons()
