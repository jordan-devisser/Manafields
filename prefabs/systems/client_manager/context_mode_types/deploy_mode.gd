extends Context_Mode
class_name Deploy_Mode

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)

func get_context_name() -> String:
	return "Deploy_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	return true

func empty_square_clicked(grid_xy : Vector2) -> bool:
	return true

func pressed_confirm() -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func pressed_cancel() -> bool:
	# Return all units to the deployment tray
	return true

func ok_to_drag(unit_data : Unit) -> bool:
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	return true

func toggle_grid() -> bool:
	return true

func cleanup():
	pass
