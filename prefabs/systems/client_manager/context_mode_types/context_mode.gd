extends Node
class_name Context_Mode

@onready var client_manager : Node2D
@onready var grid_manager : Node2D
@onready var ui_manager : CanvasLayer

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	self.client_manager = client_manager
	self.grid_manager = grid_manager
	self.ui_manager = ui_manager
	
	print("Experimental: Context_Mode superclass removed tile highlights")
	grid_manager.remove_tile_highlights()

func get_context_name() -> String:
	assert(false, "ERROR - Called method on generic Context_Mode class!")
	return ""

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	assert(false, "ERROR - Called method on generic Context_Mode class!")
	return false

func empty_square_clicked(grid_xy : Vector2) -> bool:
	assert(false, "ERROR - Called method on generic Context_Mode class!")
	return false

func pressed_confirm() -> bool:
	assert(false, "ERROR - Called method on generic Context_Mode class!")
	return false

func pressed_cancel() -> bool:
	assert(false, "ERROR - Called method on generic Context_Mode class!")
	return false

func ok_to_drag(unit_data : Unit) -> bool:
	assert(false, "ERROR - Called method on generic Context_Mode class!")
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	assert(false, "ERROR - Called method on generic Context_Mode class!")
	return false

func toggle_grid() -> bool:
	assert(false, "ERROR - Called method on generic Context_Mode class!")
	return false

func cleanup():
	assert(false, "ERROR - Called method on generic Context_Mode class!")
