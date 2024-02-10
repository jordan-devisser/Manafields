extends Context_Mode
class_name Rolling_Mode

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)

func get_context_name() -> String:
	return "Rolling_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	# Ignore
	return true

func empty_square_clicked(grid_xy : Vector2) -> bool:
	# Ignore
	return true

func pressed_confirm() -> bool:
	# Ignore
	return true

func pressed_cancel() -> bool:
	# Ignore
	return true

func ok_to_drag(unit_data : Unit) -> bool:
	# Ignore
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	# Ignore
	return true

func toggle_grid() -> bool:
	# Ignore
	return true

func cleanup():
	pass
