extends Node
class_name Context_Mode

@onready var client_manager : Node2D
@onready var grid_manager : Node2D
@onready var ui_manager : CanvasLayer

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	self.client_manager = client_manager
	self.grid_manager = grid_manager
	self.ui_manager = ui_manager

func unit_clicked(unit_data : Unit, coords : Vector2):
	assert(false, "ERROR - Called method on generic Context_Mode class!")

func empty_square_clicked(grid_xy : Vector2):
	assert(false, "ERROR - Called method on generic Context_Mode class!")

func pressed_confirm():
	assert(false, "ERROR - Called method on generic Context_Mode class!")

func pressed_cancel():
	assert(false, "ERROR - Called method on generic Context_Mode class!")

func ok_to_drag(unit_data : Unit):
	assert(false, "ERROR - Called method on generic Context_Mode class!")

func dragged_unit_dropped(unit_data : Unit, coords : Vector2):
	assert(false, "ERROR - Called method on generic Context_Mode class!")

func cleanup():
	assert(false, "ERROR - Called method on generic Context_Mode class!")
