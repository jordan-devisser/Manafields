extends Context_Mode
class_name Deploy_Mode

var grid_was_visible : bool

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	# Record initial state of grid toggle off/on (in order to set it back on cleanup)
	self.grid_was_visible = grid_manager.grid_visible
	
	# Toggle the grid on during movement if it is off
	if !self.grid_was_visible:
		grid_manager.show_grid()
	
	ui_manager.enable_cancel_confirm_buttons()

func get_context_name() -> String:
	return "Deploy_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func empty_square_clicked(grid_xy : Vector2) -> bool:
	# No behaviour
	return true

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
	# No behaviour
	return true

func cleanup():
	# Set grid visibility toggle back to user default prior to move context
	if self.grid_was_visible:
		grid_manager.show_grid()
	else:
		grid_manager.hide_grid()
	
	ui_manager.disable_cancel_confirm_buttons()
