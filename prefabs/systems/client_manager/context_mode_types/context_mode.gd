extends Node
class_name Context_Mode

@onready var client_manager = get_tree().get_root().get_node("Main").get_node("Client_Manager")
@onready var grid_manager = get_tree().get_root().get_node("Main").get_node("Grid_Manager")
@onready var ui_manager = get_tree().get_root().get_node("Main").get_node("UI_Manager")


func unit_clicked(unit_data : Unit):
	assert(false, "ERROR - Called method on generic Context_Mode class!")

func empty_square_clicked():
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
