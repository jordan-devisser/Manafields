extends Context_Mode
class_name Orcs_Faction_Mode

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)

	ui_manager.enable_cancel_confirm_buttons()

func get_context_name() -> String:
	return "Orcs_Faction_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func empty_square_clicked(grid_xy : Vector2) -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func pressed_confirm() -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func pressed_cancel() -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func ok_to_drag(unit_data : Unit) -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func toggle_grid() -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func cleanup():
	ui_manager.disable_cancel_confirm_buttons()
