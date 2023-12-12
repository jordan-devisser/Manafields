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
	
	# spawn deployment tray prefab (via the grid manager)
	# populate with units
	# register listeners for mouse click&hold on the tray controls to slide it L/R

func get_context_name() -> String:
	return "Deploy_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	# If the unit is in the deployment tray, or in the deployment zone,
	# select them.
	
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func empty_square_clicked(grid_xy : Vector2) -> bool:
	# No behaviour
	return true

func pressed_confirm() -> bool:
	# If the player's deployment tray is empty, submit the deployment
	
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func pressed_cancel() -> bool:
	# Return all units to the deployment tray
	return true

func ok_to_drag(unit_data : Unit) -> bool:
	# If the unit is the selected unit, continue
	
	# If the unit is in the deployment zone, or on the tray, return true
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	# If the unit was deployed and the drop position is on the tray, return them to tray and free up position
	
	# Else if unit was on tray and was dropped in DZ, record their deploy pos and remove them from tray units pending
	# Remember to check all taken squares (none of which will be in the grid array)
	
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
